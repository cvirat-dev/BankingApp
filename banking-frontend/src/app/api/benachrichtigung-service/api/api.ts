export * from './benachrichtigungController.service';
import { BenachrichtigungControllerService } from './benachrichtigungController.service';
export * from './wsTicketController.service';
import { WsTicketControllerService } from './wsTicketController.service';
export const APIS = [BenachrichtigungControllerService, WsTicketControllerService];
